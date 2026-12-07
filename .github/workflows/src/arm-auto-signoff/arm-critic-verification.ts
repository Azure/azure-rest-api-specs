import { parseCriticVerdict } from "./arm-semantic-review.ts";

const CRITIC_AGENT = "arm-api-review-critic-runtime";

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

/**
 * Verifies the declared verdict against Copilot JSON events in GitHub-hosted job logs.
 * Only a successful, synchronous invocation of the configured Critic counts. Reviewer messages,
 * tool arguments quoting a verdict, and PR content are not verification evidence.
 */
export function verifyFinalCriticVerdict(
  jobLog: string,
  declaredMarker: string,
  target: string,
  headSha: string,
): void {
  const calls = new Map<
    string,
    { prompt: string; spawned: boolean; marker?: string; completedAt?: number }
  >();
  let recordedAt: number | undefined;
  let recordCallId: string | undefined;
  let recordCompleted = false;
  let finalCallId: string | undefined;
  let sessionId: string | undefined;
  let finished = false;

  for (const [index, line] of jobLog.split(/\r?\n/).entries()) {
    // Actions prepends its own timestamp. JSON output escapes embedded tool/model newlines.
    const text = line.replace(/^\uFEFF?\d{4}-\d\d-\d\dT[\d:.]+Z /, "");
    if (!text.startsWith("{")) continue;
    if (!sessionId && !/^\{\s*"type"\s*:\s*"session.start"/.test(text)) continue;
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
      if (
        data.toolName === "safeoutputs-record_arm_semantic_review" ||
        (data.mcpServerName === "safeoutputs" && data.mcpToolName === "record_arm_semantic_review")
      ) {
        if (recordedAt !== undefined || typeof data.toolCallId !== "string") {
          throw new Error("Missing or multiple ARM semantic result calls");
        }
        recordedAt = index;
        recordCallId = data.toolCallId;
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
        recordCompleted = data.success === true;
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
        call.marker = /^<!-- (critic-verdict: .*) -->$/.exec(header)?.[1];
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
