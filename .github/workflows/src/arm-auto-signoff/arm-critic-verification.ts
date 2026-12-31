import { parseCriticVerdict, type SemanticReviewResult } from "./arm-semantic-review.ts";

const CRITIC_AGENT = "arm-api-review-critic-runtime";

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

function verdictBodyMatches(content: string, marker: string): boolean {
  const expected = parseCriticVerdict(marker);
  const unfencedLines: string[] = [];
  let fence: string | undefined;
  for (const line of content.split(/\r?\n/)) {
    const delimiter = /^ {0,3}(`{3,}|~{3,})(.*)$/.exec(line);
    if (fence) {
      if (
        delimiter &&
        delimiter[1][0] === fence[0] &&
        delimiter[1].length >= fence.length &&
        delimiter[2].trim() === ""
      ) {
        fence = undefined;
      }
    } else if (delimiter) {
      fence = delimiter[1];
    } else {
      unfencedLines.push(line);
    }
  }
  if (fence) return false;

  const sections = [
    ...unfencedLines
      .join("\n")
      .matchAll(/^### Verdict[ \t]*\r?\n([\s\S]*?)(?=^#{1,3} |\s*(?![\s\S]))/gim),
  ];
  if (sections.length !== 1) return false;
  const section = sections[0][1];
  if (!section) return false;

  const values = new Map<string, string>();
  for (const rawLine of section.split(/\r?\n/)) {
    const line = rawLine.replace(/[*`]/g, "").trim();
    const match =
      /^[-*]\s*(Finding accuracy|Graph integrity|Reconciliation accuracy|Coverage quality)\s*:\s*([^—|]+)/i.exec(
        line,
      ) ??
      /^\|\s*(Finding accuracy|Graph integrity|Reconciliation accuracy|Coverage quality)\s*\|\s*([^|]+)/i.exec(
        line,
      );
    if (!match) continue;
    const key = match[1].toLowerCase();
    if (values.has(key)) return false;
    values.set(key, match[2].trim().toLowerCase().replace(/\s+/g, "-"));
  }
  const normalized = (key: string) =>
    values
      .get(key)
      ?.replace(/^n\/a$/, "na")
      .replace(/^fail:\s*-?fabrication$/, "fail-fabrication");
  return (
    normalized("finding accuracy") === expected.finding &&
    normalized("graph integrity") === expected.graph &&
    normalized("reconciliation accuracy") === expected.reconciliation &&
    normalized("coverage quality") === expected.coverage
  );
}

function matchesRecording(args: unknown, result: SemanticReviewResult): boolean {
  return (
    isRecord(args) &&
    Object.keys(args).length === 6 &&
    args.blocking_count === String(result.blockingCount) &&
    args.new_blocking_count === String(result.newBlockingCount) &&
    args.scope === result.reviewScope &&
    args.completeness === result.completion &&
    args.incomplete_reason === result.incompleteReason &&
    args.critic_verdict === result.criticVerdict
  );
}

function isCliRecordCommand(command: unknown, result: SemanticReviewResult): boolean {
  if (typeof command !== "string") return false;
  const text = command.replace(/\\\r?\n[ \t]*/g, " ").trim();
  const prefix = /^safeoutputs[ \t]+record_arm_semantic_review(?:[ \t]+|$)/.exec(text);
  if (!prefix) return false;
  const args = text.slice(prefix[0].length);
  const options = new Map<string, string>();
  const option =
    /[ \t]*--([a-z_]+)[ \t]+(?:'([^'\r\n]*)'|"([^"$`\\\r\n]*)"|([A-Za-z0-9_./#:=|-]+))(?=[ \t]|$)/gy;
  while (option.lastIndex < args.length) {
    const match = option.exec(args);
    if (!match || options.has(match[1])) throw new Error("Invalid ARM semantic record command");
    options.set(match[1], match[2] ?? match[3] ?? match[4]);
  }
  if (!matchesRecording(Object.fromEntries(options), result)) {
    throw new Error("ARM semantic result does not match the recorded command");
  }
  return true;
}

function runtimeEvents(jobLog: string): (string | null)[] {
  let activeAttempt: string | undefined;
  let lastAttempt = 0;
  let sessionId: string | undefined;
  let events: (string | null)[] = [];
  let result: string | undefined;
  let successfulAttempt: string | undefined;
  let startedSession = false;
  let endedSession = false;

  for (const line of jobLog.split(/\r?\n/)) {
    const text = line.replace(/^\uFEFF?\d{4}-\d\d-\d\dT[\d:.]+Z /, "");
    const started = /^\[copilot-harness\] attempt (\d+): process started \(pid=\d+\)$/.exec(text);
    if (started) {
      if (activeAttempt || Number(started[1]) !== lastAttempt + 1) {
        throw new Error("Ambiguous ARM reviewer process sequence");
      }
      activeAttempt = started[1];
      lastAttempt = Number(activeAttempt);
      result = undefined;
      successfulAttempt = undefined;
      startedSession = false;
      endedSession = false;
      continue;
    }
    const closed = /^\[copilot-harness\] attempt (\d+): process closed exitCode=(\d+)\b/.exec(text);
    if (closed) {
      if (closed[1] !== activeAttempt) throw new Error("Ambiguous ARM reviewer process boundary");
      activeAttempt = undefined;
      if (closed[2] === "0") successfulAttempt = closed[1];
      else if (startedSession) events.push(null);
      continue;
    }
    const success = /^\[copilot-harness\] success on attempt (\d+):/.exec(text);
    if (success) {
      if (activeAttempt || success[1] !== successfulAttempt || !result) {
        throw new Error("ARM reviewer runtime did not finish successfully");
      }
      return [...events, result];
    }
    if (!activeAttempt || !text.startsWith("{")) continue;
    if (!startedSession && !/^\{\s*"type"\s*:\s*"session.start"/.test(text)) continue;
    const event: unknown = JSON.parse(text);
    if (!isRecord(event)) continue;
    if (endedSession) continue;
    if (event.type === "session.start" && !event.agentId) {
      if (startedSession || !isRecord(event.data) || typeof event.data.sessionId !== "string") {
        throw new Error("Ambiguous ARM reviewer runtime session");
      }
      startedSession = true;
      if (sessionId !== event.data.sessionId) {
        sessionId = event.data.sessionId;
        events = [text];
      }
    } else if (event.type === "result") {
      if (event.sessionId !== sessionId) throw new Error("Mismatched ARM reviewer runtime session");
      result = event.exitCode === 0 ? text : undefined;
      endedSession = true;
    } else if (sessionId) {
      events.push(text);
    }
  }
  throw new Error("ARM reviewer runtime did not finish successfully");
}

/**
 * Verifies the declared verdict against Copilot JSON events in GitHub-hosted job logs.
 * Only a successful, synchronous invocation of the configured Critic counts. Reviewer messages,
 * tool arguments quoting a verdict, and PR content are not verification evidence.
 */
export function verifyFinalCriticVerdict(
  jobLog: string,
  result: SemanticReviewResult,
  target: string,
  headSha: string,
): void {
  const declaredMarker = result.criticVerdict;
  const calls = new Map<
    string,
    { prompt: string; spawned: boolean; marker?: string; completedAt?: number }
  >();
  let recordedAt: number | undefined;
  let recordCallId: string | undefined;
  let recordCompleted = false;
  let cliRecord = false;
  let finalCallId: string | undefined;
  let sessionId: string | undefined;
  let finished = false;

  for (const [index, text] of runtimeEvents(jobLog).entries()) {
    if (text === null) {
      const call = finalCallId ? calls.get(finalCallId) : undefined;
      if (call && call.completedAt === undefined) call.completedAt = index;
      continue;
    }
    const event: unknown = JSON.parse(text);
    if (!isRecord(event)) continue;
    if (event.type === "result") {
      if (!sessionId || event.sessionId !== sessionId || event.exitCode !== 0) {
        throw new Error("ARM reviewer runtime did not finish successfully");
      }
      finished = true;
      // Later post-processing steps can print model-writable files. They are not runtime evidence.
      break;
    }
    if (!isRecord(event.data)) continue;
    const data = event.data;
    if (event.type === "session.start" && !event.agentId) {
      if (sessionId || typeof data.sessionId !== "string") {
        throw new Error("Ambiguous ARM reviewer runtime session");
      }
      sessionId = data.sessionId;
    }
    if (!sessionId) continue;
    if (event.type === "tool.execution_start") {
      if (event.agentId || data.parentToolCallId) continue;
      const mcpRecord =
        data.toolName === "safeoutputs-record_arm_semantic_review" ||
        (data.mcpServerName === "safeoutputs" && data.mcpToolName === "record_arm_semantic_review");
      if (mcpRecord && !matchesRecording(data.arguments, result)) {
        throw new Error("ARM semantic result does not match the recorded arguments");
      }
      if (
        mcpRecord ||
        (data.toolName === "bash" &&
          isRecord(data.arguments) &&
          isCliRecordCommand(data.arguments.command, result))
      ) {
        if (recordedAt !== undefined || typeof data.toolCallId !== "string") {
          throw new Error("Missing or multiple ARM semantic result calls");
        }
        recordedAt = index;
        recordCallId = data.toolCallId;
        cliRecord = data.toolName === "bash";
      }
      if (
        data.toolName !== "task" ||
        !isRecord(data.arguments) ||
        data.arguments.agent_type !== CRITIC_AGENT
      ) {
        continue;
      }
      if (
        typeof data.toolCallId !== "string" ||
        calls.has(data.toolCallId) ||
        data.arguments.mode !== "sync" ||
        typeof data.arguments.prompt !== "string"
      ) {
        throw new Error("Invalid ARM Critic dispatch evidence");
      }
      if (finalCallId && calls.get(finalCallId)?.completedAt === undefined) {
        throw new Error("ARM Critic dispatches must be sequential");
      }
      finalCallId = data.toolCallId;
      calls.set(finalCallId, { prompt: data.arguments.prompt, spawned: false });
    } else if (event.type === "subagent.started" && typeof data.toolCallId === "string") {
      const call = calls.get(data.toolCallId);
      if (call && data.agentName === CRITIC_AGENT) call.spawned = true;
    } else if (
      event.type === "tool.execution_complete" &&
      !event.agentId &&
      !data.parentToolCallId &&
      typeof data.toolCallId === "string"
    ) {
      if (data.toolCallId === recordCallId) {
        recordCompleted =
          data.success === true &&
          (!cliRecord || (isRecord(data.shellExecution) && data.shellExecution.exitCode === 0));
      }
      const call = calls.get(data.toolCallId);
      if (!call) continue;
      if (call.completedAt !== undefined) throw new Error("Duplicate ARM Critic completion");
      call.completedAt = index;
      if (
        data.success === true &&
        isRecord(data.result) &&
        typeof data.result.content === "string"
      ) {
        const header = data.result.content.trim().split(/\r?\n/, 1)[0];
        const marker = /^<!-- (critic-verdict: .*) -->$/.exec(header)?.[1];
        if (marker && verdictBodyMatches(data.result.content, marker)) call.marker = marker;
      }
    }
  }

  const finalCall = finalCallId ? calls.get(finalCallId) : undefined;
  if (
    !finished ||
    !recordCompleted ||
    !finalCall?.spawned ||
    finalCall.marker !== declaredMarker ||
    finalCall.completedAt === undefined ||
    recordedAt === undefined ||
    finalCall.completedAt >= recordedAt
  ) {
    throw new Error("Final ARM Critic verification is missing, unfinished, or does not match");
  }
  const verdict = parseCriticVerdict(declaredMarker);
  if (
    verdict.target !== target ||
    verdict.iteration !== calls.size ||
    !finalCall.prompt.split(/\r?\n/).includes(`Review target: ${target}`) ||
    !finalCall.prompt.split(/\r?\n/).includes(`Session SHA: ${headSha}`)
  ) {
    throw new Error("Final ARM Critic verification does not match the review session");
  }
}
