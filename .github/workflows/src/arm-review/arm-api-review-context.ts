import { readFile, writeFile } from "node:fs/promises";

/** Validated workflow correlation used to normalize the generated ARM review prompt context. */
export type ArmReviewTarget = {
  repository: string;
  pullNumber: string;
  headSha: string;
  runId: string;
  runAttempt: string;
};

function isPositiveInteger(value: string) {
  return /^[1-9]\d*$/.test(value) && Number.isSafeInteger(Number(value));
}

/**
 * Normalizes the single generated GitHub context in the system prompt from a trusted target.
 * @param prompt Complete generated prompt, including the system prefix and review instructions.
 * @param target Validated repository, PR number, pinned head SHA, workflow run, and attempt.
 * @returns The normalized prompt, preserving unrelated fields and all bytes outside the context.
 * @throws If the target is invalid or generated context is missing, malformed, or conflicting.
 */
export function normalizeArmReviewContext(prompt: string, target: ArmReviewTarget): string {
  if (
    !/^[A-Za-z0-9_.-]+\/[A-Za-z0-9_.-]+$/.test(target.repository) ||
    !isPositiveInteger(target.pullNumber) ||
    !isPositiveInteger(target.runId) ||
    !isPositiveInteger(target.runAttempt) ||
    !/^[0-9a-f]{40}$/i.test(target.headSha)
  ) {
    throw new Error("Invalid trusted ARM review target");
  }

  const systemEnd = prompt.search(/^<\/system>\r?$/m);
  const prefix = prompt.slice(0, systemEnd);
  const openings = [...prefix.matchAll(/^<github-context>\r?$/gm)];
  const closings = [...prefix.matchAll(/^<\/github-context>\r?$/gm)];
  if (systemEnd < 0 || openings.length !== 1 || closings.length !== 1) {
    throw new Error("Expected one generated GitHub context before the review instructions");
  }
  const start = openings[0].index + openings[0][0].length;
  const end = closings[0].index;
  if (end < start) {
    throw new Error("Invalid generated GitHub context boundaries");
  }
  const lines = prompt.slice(start, end).split("\n");
  const readField = (name: string) => {
    const marker = `- **${name}**: `;
    const matches = lines.filter((line) => line.startsWith(marker));
    if (matches.length !== 1) {
      throw new Error(`Expected one generated GitHub context field: ${name}`);
    }
    return matches[0].slice(marker.length).trim();
  };
  if (
    readField("repository") !== target.repository ||
    readField("workflow-run-id") !== target.runId
  ) {
    throw new Error("Generated GitHub context does not match the trusted repository/run");
  }
  const pullNumber = readField("pull-request-number");
  if (pullNumber !== "#false" && pullNumber !== `#${target.pullNumber}`) {
    throw new Error("Generated GitHub context refers to a different pull request");
  }

  const fields = new Map([
    ["pull-request-number", `#${target.pullNumber}`],
    ["review-head-sha", target.headSha],
    ["review-run-attempt", target.runAttempt],
  ]);
  for (const [name, value] of fields) {
    const marker = `- **${name}**: `;
    const indexes = lines.flatMap((line, index) => (line.startsWith(marker) ? [index] : []));
    if (indexes.length > 1) {
      throw new Error(`Duplicate generated GitHub context field: ${name}`);
    }
    if (indexes.length === 1) {
      if (name !== "pull-request-number" && readField(name) !== value) {
        throw new Error(`Conflicting generated GitHub context field: ${name}`);
      }
      const ending = lines[indexes[0]].endsWith("\r") ? "\r" : "";
      lines[indexes[0]] = `${marker}${value}${ending}`;
    } else {
      const ending = lines.some((line) => line.endsWith("\r")) ? "\r" : "";
      lines.splice(lines.length - 1, 0, `${marker}${value}${ending}`);
    }
  }
  return prompt.slice(0, start) + lines.join("\n") + prompt.slice(end);
}

/**
 * Normalizes a generated prompt file only after all target and context validation succeeds.
 * @param path Path to the generated UTF-8 prompt file.
 * @param target Validated workflow correlation for the review being prepared.
 * @returns Resolves after writing the normalized prompt.
 * @throws For invalid context or file I/O failures; validation failures leave the file untouched.
 */
export async function prepareArmReviewContext(path: string, target: ArmReviewTarget) {
  const prompt = await readFile(path, "utf8");
  const normalized = normalizeArmReviewContext(prompt, target);
  await writeFile(path, normalized);
}
